part of 'leads_bloc.dart';

class LeadsState extends Equatable {
  final List<LeadEntity> leads;
  final String search;

  final int page;
  final bool hasNextPage;
  final bool isLoading;
  final bool isLoadingMore;

  final bool isOffline;
  final String? error;
  final String? loadMoreError;

  const LeadsState({
    this.leads = const <LeadEntity>[],
    this.search = '',
    this.page = 1,
    this.hasNextPage = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isOffline = false,
    this.error,
    this.loadMoreError,
  });

  LeadsState copyWith({
    List<LeadEntity>? leads,
    String? search,
    int? page,
    bool? hasNextPage,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isOffline,
    String? error,
    String? loadMoreError,
  }) => LeadsState(
    leads: leads ?? this.leads,
    search: search ?? this.search,
    page: page ?? this.page,
    hasNextPage: hasNextPage ?? this.hasNextPage,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isOffline: isOffline ?? this.isOffline,
    error: error,
    loadMoreError: loadMoreError,
  );

  @override
  List<Object?> get props => <Object?>[
    leads,
    search,
    page,
    hasNextPage,
    isLoading,
    isLoadingMore,
    isOffline,
    error,
    loadMoreError,
  ];
}
