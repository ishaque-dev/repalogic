part of 'lead_sync_cubit.dart';

class LeadSyncState extends Equatable {
  final int pendingCount;
  final bool isSyncing;

  final String? message;
  final int messageId;

  const LeadSyncState({
    this.pendingCount = 0,
    this.isSyncing = false,
    this.message,
    this.messageId = 0,
  });

  LeadSyncState copyWith({int? pendingCount, bool? isSyncing}) => LeadSyncState(
    pendingCount: pendingCount ?? this.pendingCount,
    isSyncing: isSyncing ?? this.isSyncing,
    message: message,
    messageId: messageId,
  );

  LeadSyncState withMessage(String text) => LeadSyncState(
    pendingCount: pendingCount,
    isSyncing: isSyncing,
    message: text,
    messageId: messageId + 1,
  );

  @override
  List<Object?> get props => <Object?>[
    pendingCount,
    isSyncing,
    message,
    messageId,
  ];
}
