/// Typed result wrapper returned across repository and booking boundaries.
sealed class Result<T> {
  const Result();

  R fold<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) err,
  }) => switch (this) {
    Ok<T>(:final value) => ok(value),
    Err<T>(:final failure) => err(failure),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Typed domain/data failure codes mapped to friendly UI copy.
enum Failure {
  venueLoadFailed,
  seatTaken,
  seatBlocked,
  limitReached,
  alreadySoldOut,
  conflictAtConfirm,
  ticketSaveFailed,
  imageSaveFailed,
}

extension FailureCopy on Failure {
  String get message => switch (this) {
    Failure.venueLoadFailed => 'Could not load seating chart.',
    Failure.seatTaken => 'This seat is taken.',
    Failure.seatBlocked => 'This seat is not available for sale.',
    Failure.limitReached => 'Seat selection limit reached.',
    Failure.alreadySoldOut => 'Sold out — no seats remaining.',
    Failure.conflictAtConfirm => 'Some of your seats were just taken.',
    Failure.ticketSaveFailed => 'Could not save receipt on this device.',
    Failure.imageSaveFailed => 'Could not save ticket image.',
  };
}
