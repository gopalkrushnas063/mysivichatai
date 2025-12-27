import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import 'package:mysivichatai/viewmodels/home_viewmodel.dart';
import 'package:uuid/uuid.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../repositories/api_repository.dart';

class ChatViewModel extends StateNotifier<ChatState> {
  final ApiRepository apiRepository;
  final String userId;

  ChatViewModel({
    required this.apiRepository,
    required this.userId,
    required User user,
  }) : super(ChatState.initial(user: user));

  Future<void> fetchReceiverMessages() async {
    if (state.isLoading) return;
    
    state = state.copyWith(isLoading: true);
    
    try {
      final messages = await apiRepository.fetchRandomMessages(count: 5);
      
      final newMessages = messages.map((text) {
        return Message(
          id: const Uuid().v4(),
          text: text,
          timestamp: DateTime.now(),
          type: MessageType.receiver,
          userId: userId,
        );
      }).toList();
      
      state = state.copyWith(
        messages: [...state.messages, ...newMessages],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to fetch messages',
        isLoading: false,
      );
    }
  }

  void sendMessage(String text) {
    if (text.isEmpty) return;
    
    final newMessage = Message(
      id: const Uuid().v4(),
      text: text,
      timestamp: DateTime.now(),
      type: MessageType.sender,
      userId: 'current_user',
    );
    
    state = state.copyWith(
      messages: [...state.messages, newMessage],
    );
    
    // After sending, fetch receiver messages
    Future.delayed(const Duration(seconds: 1), () {
      fetchReceiverMessages();
    });
  }

  Future<void> fetchWordMeaning(String word) async {
    final meaning = await apiRepository.fetchWordMeaning(word);
    state = state.copyWith(selectedWordMeaning: meaning);
  }

  void clearWordMeaning() {
    state = state.copyWith(selectedWordMeaning: null);
  }
}

class ChatState {
  final User user;
  final List<Message> messages;
  final bool isLoading;
  final String? error;
  final String? selectedWordMeaning;

  ChatState({
    required this.user,
    required this.messages,
    required this.isLoading,
    this.error,
    this.selectedWordMeaning,
  });

  factory ChatState.initial({required User user}) {
    return ChatState(
      user: user,
      messages: [],
      isLoading: false,
    );
  }

  ChatState copyWith({
    User? user,
    List<Message>? messages,
    bool? isLoading,
    String? error,
    String? selectedWordMeaning,
  }) {
    return ChatState(
      user: user ?? this.user,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      selectedWordMeaning: selectedWordMeaning ?? this.selectedWordMeaning,
    );
  }
}

final chatViewModelProvider = StateNotifierProvider.family<ChatViewModel, ChatState, String>(
  (ref, userId) {
    final apiRepository = ref.read(apiRepositoryProvider);
    final user = ref.watch(homeViewModelProvider.select((state) {
      return state.users.firstWhere((u) => u.id == userId);
    }));
    
    return ChatViewModel(
      apiRepository: apiRepository,
      userId: userId,
      user: user,
    );
  },
);

final apiRepositoryProvider = Provider<ApiRepository>((ref) {
  return ApiRepository(client: http.Client());
});