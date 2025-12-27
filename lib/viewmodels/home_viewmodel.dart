import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';

enum HomeTab { users, chatHistory }

class HomeViewModel extends StateNotifier<HomeState> {
  HomeViewModel() : super(HomeState.initial());

  void switchTab(HomeTab tab) {
    state = state.copyWith(selectedTab: tab);
  }

  void addUser(String name) {
    if (name.isEmpty) return;
    
    final colors = ['blue', 'green', 'orange', 'purple', 'red', 'teal', 'pink', 'indigo'];
    final colorIndex = state.users.length % colors.length;
    
    final newUser = User(
      id: const Uuid().v4(),
      name: name,
      lastSeen: DateTime.now(),
      isOnline: true,
      avatarColor: colors[colorIndex],
    );
    
    final updatedUsers = [...state.users, newUser];
    state = state.copyWith(users: updatedUsers);
  }

  void updateLastMessage(String userId, String message) {
    final updatedUsers = state.users.map((user) {
      if (user.id == userId) {
        return user.copyWith(
          lastMessage: message,
          lastMessageTime: DateTime.now(),
        );
      }
      return user;
    }).toList();
    
    state = state.copyWith(users: updatedUsers);
  }

  void saveScrollPosition(HomeTab tab, double position) {
    final updatedPositions = Map<HomeTab, double>.from(state.scrollPositions);
    updatedPositions[tab] = position;
    state = state.copyWith(scrollPositions: updatedPositions);
  }
}

class HomeState {
  final HomeTab selectedTab;
  final List<User> users;
  final Map<HomeTab, double> scrollPositions;

  HomeState({
    required this.selectedTab,
    required this.users,
    required this.scrollPositions,
  });

  factory HomeState.initial() {
    return HomeState(
      selectedTab: HomeTab.users,
      users: _initialUsers(),
      scrollPositions: {
        HomeTab.users: 0.0,
        HomeTab.chatHistory: 0.0,
      },
    );
  }

  static List<User> _initialUsers() {
    final colors = ['blue', 'green', 'orange', 'purple', 'red', 'teal', 'pink', 'indigo'];
    
    return [
      User(
        id: '1',
        name: 'Alice Johnson',
        lastSeen: DateTime.now(),
        lastMessage: 'See you tomorrow!',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
        isOnline: true,
        avatarColor: colors[0],
      ),
      User(
        id: '2',
        name: 'Bob Smith',
        lastSeen: DateTime.now().subtract(const Duration(minutes: 2)),
        lastMessage: 'Thanks for the help',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
        isOnline: false,
        avatarColor: colors[1],
      ),
      User(
        id: '3',
        name: 'Carol Williams',
        lastSeen: DateTime.now(),
        lastMessage: 'Let\'s catch up soon',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 3)),
        isOnline: true,
        avatarColor: colors[2],
      ),
      User(
        id: '4',
        name: 'David Brown',
        lastSeen: DateTime.now().subtract(const Duration(hours: 1)),
        lastMessage: 'Got it, thanks!',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 5)),
        isOnline: false,
        avatarColor: colors[3],
      ),
      User(
        id: '5',
        name: 'Emma Davis',
        lastSeen: DateTime.now(),
        lastMessage: 'Perfect, see you then',
        lastMessageTime: DateTime.now().subtract(const Duration(minutes: 30)),
        isOnline: true,
        avatarColor: colors[4],
      ),
      User(
        id: '6',
        name: 'Frank Miller',
        lastSeen: DateTime.now().subtract(const Duration(minutes: 5)),
        lastMessage: 'That sounds great',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 4)),
        isOnline: false,
        avatarColor: colors[5],
      ),
      User(
        id: '7',
        name: 'Grace Wilson',
        lastSeen: DateTime.now(),
        lastMessage: 'I\'ll check it out',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 6)),
        isOnline: true,
        avatarColor: colors[6],
      ),
      User(
        id: '8',
        name: 'Henry Moore',
        lastSeen: DateTime.now().subtract(const Duration(days: 1)),
        lastMessage: 'Hello there!',
        lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
        isOnline: false,
        avatarColor: colors[7],
      ),
    ];
  }

  HomeState copyWith({
    HomeTab? selectedTab,
    List<User>? users,
    Map<HomeTab, double>? scrollPositions,
  }) {
    return HomeState(
      selectedTab: selectedTab ?? this.selectedTab,
      users: users ?? this.users,
      scrollPositions: scrollPositions ?? this.scrollPositions,
    );
  }
}

final homeViewModelProvider = StateNotifierProvider<HomeViewModel, HomeState>(
  (ref) => HomeViewModel(),
);