part of 'leads_bloc.dart';

sealed class LeadsEvent extends Equatable {
  const LeadsEvent();

  @override
  List<Object?> get props => <Object?>[];
}

sealed class LeadsQueryEvent extends LeadsEvent {
  const LeadsQueryEvent();
}

final class LeadsStarted extends LeadsQueryEvent {
  const LeadsStarted();
}

final class LeadsRefreshed extends LeadsQueryEvent {
  const LeadsRefreshed();
}

final class LeadsSearchChanged extends LeadsQueryEvent {
  final String search;

  const LeadsSearchChanged(this.search);

  @override
  List<Object?> get props => <Object?>[search];
}

final class LeadsNextPageRequested extends LeadsEvent {
  const LeadsNextPageRequested();
}

final class LeadsChangedOnPhone extends LeadsEvent {
  const LeadsChangedOnPhone();
}

final class LeadsConnectionLost extends LeadsEvent {
  const LeadsConnectionLost();
}
