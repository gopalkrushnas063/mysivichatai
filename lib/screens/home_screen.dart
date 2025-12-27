import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mysivichatai/models/user_model.dart';
import '../viewmodels/home_viewmodel.dart';
import 'chat_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _usersScrollController;
  late ScrollController _historyScrollController;
  bool _showAppBar = true;
  double _lastScrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _usersScrollController = ScrollController();
    _historyScrollController = ScrollController();
    
    _setupScrollListeners();
    _tabController.addListener(_onTabChanged);
  }

  void _setupScrollListeners() {
    _usersScrollController.addListener(() {
      _handleScroll(_usersScrollController);
    });
    
    _historyScrollController.addListener(() {
      _handleScroll(_historyScrollController);
    });
  }

  void _handleScroll(ScrollController controller) {
    final currentOffset = controller.offset;
    
    if (currentOffset > _lastScrollOffset && currentOffset > 100) {
      if (_showAppBar) {
        setState(() => _showAppBar = false);
      }
    } else if (currentOffset < _lastScrollOffset) {
      if (!_showAppBar) {
        setState(() => _showAppBar = true);
      }
    }
    
    _lastScrollOffset = currentOffset;
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      final viewModel = ref.read(homeViewModelProvider.notifier);
      viewModel.switchTab(
        _tabController.index == 0 ? HomeTab.users : HomeTab.chatHistory,
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _usersScrollController.dispose();
    _historyScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeViewModelProvider);
    final viewModel = ref.read(homeViewModelProvider.notifier);

    // Sync tab controller with state
    if (_tabController.index != (state.selectedTab == HomeTab.users ? 0 : 1)) {
      _tabController.animateTo(state.selectedTab == HomeTab.users ? 0 : 1);
    }

    return Scaffold(
      appBar: _showAppBar ? _buildAppBar() : null,
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUsersTab(state, viewModel),
          _buildChatHistoryTab(state, viewModel),
        ],
      ),
      floatingActionButton: state.selectedTab == HomeTab.users
          ? FloatingActionButton(
              onPressed: () => _addUser(context, viewModel),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Users'),
      bottom: TabBar(
        controller: _tabController,
        labelColor: Colors.blue,
        unselectedLabelColor: Colors.grey,
        indicatorColor: Colors.blue,
        tabs: const [
          Tab(text: 'Users List'),
          Tab(text: 'Chat History'),
        ],
      ),
    );
  }

  Widget _buildUsersTab(HomeState state, HomeViewModel viewModel) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollEndNotification) {
          viewModel.saveScrollPosition(
            HomeTab.users,
            _usersScrollController.offset,
          );
        }
        return false;
      },
      child: ListView.builder(
        controller: _usersScrollController,
        padding: const EdgeInsets.only(top: 8, bottom: 80),
        itemCount: state.users.length,
        itemBuilder: (context, index) {
          final user = state.users[index];
          return _buildUserListItem(user);
        },
      ),
    );
  }

  Widget _buildUserListItem(User user) {
    return ListTile(
      leading: _buildAvatar(user.initial, user.isOnline, user.avatarColor),
      title: Text(
        user.name,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        user.isOnline ? 'Online' : _formatLastSeen(user.lastSeen),
        style: TextStyle(
          color: user.isOnline ? Colors.green : Colors.grey[600],
          fontSize: 12,
        ),
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ChatScreen(userId: user.id),
          ),
        );
      },
    );
  }

  Widget _buildChatHistoryTab(HomeState state, HomeViewModel viewModel) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollEndNotification) {
          viewModel.saveScrollPosition(
            HomeTab.chatHistory,
            _historyScrollController.offset,
          );
        }
        return false;
      },
      child: ListView.builder(
        controller: _historyScrollController,
        padding: const EdgeInsets.only(top: 8, bottom: 80),
        itemCount: state.users.length,
        itemBuilder: (context, index) {
          final user = state.users[index];
          return _buildChatHistoryItem(user);
        },
      ),
    );
  }

  Widget _buildChatHistoryItem(User user) {
    return ListTile(
      leading: _buildAvatar(user.initial, user.isOnline, user.avatarColor),
      title: Text(
        user.name,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        user.lastMessage ?? 'No messages yet',
        style: TextStyle(
          color: Colors.grey[700],
          fontSize: 14,
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (user.lastMessageTime != null)
            Text(
              _formatMessageTime(user.lastMessageTime!),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          const SizedBox(height: 4),
          if (user.isOnline)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ChatScreen(userId: user.id),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(String initial, bool isOnline, String colorName) {
    Color color;
    switch (colorName) {
      case 'green':
        color = Colors.green;
        break;
      case 'orange':
        color = Colors.orange;
        break;
      case 'purple':
        color = Colors.purple;
        break;
      case 'red':
        color = Colors.red;
        break;
      case 'teal':
        color = Colors.teal;
        break;
      case 'pink':
        color = Colors.pink;
        break;
      case 'indigo':
        color = Colors.indigo;
        break;
      default:
        color = Colors.blue;
    }

    return Stack(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Center(
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _formatLastSeen(DateTime? lastSeen) {
    if (lastSeen == null) return 'Never seen';
    
    final now = DateTime.now();
    final difference = now.difference(lastSeen);
    
    if (difference.inDays > 365) {
      return 'Last seen a year ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return 'Last seen $months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 7) {
      final weeks = (difference.inDays / 7).floor();
      return 'Last seen $weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays > 0) {
      return 'Last seen ${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return 'Last seen ${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return 'Last seen ${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  String _formatMessageTime(DateTime time) {
    final now = DateTime.now();
    
    if (now.difference(time).inDays == 0) {
      return DateFormat('h:mm a').format(time);
    } else if (now.difference(time).inDays == 1) {
      return 'Yesterday';
    } else if (now.difference(time).inDays < 7) {
      return DateFormat('EEEE').format(time);
    } else {
      return DateFormat('MMM d').format(time);
    }
  }

  void _addUser(BuildContext context, HomeViewModel viewModel) {
    final textController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add User'),
        content: TextField(
          controller: textController,
          decoration: const InputDecoration(
            hintText: 'Enter user name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (textController.text.isNotEmpty) {
                viewModel.addUser(textController.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('User "${textController.text}" added'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}