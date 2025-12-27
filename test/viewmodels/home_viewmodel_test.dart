import 'package:flutter_test/flutter_test.dart';
import 'package:mysivichatai/viewmodels/home_viewmodel.dart';

void main() {
  group('HomeViewModel', () {
    late HomeViewModel viewModel;

    setUp(() {
      viewModel = HomeViewModel();
    });

    test('initial state has correct values', () {
      expect(viewModel.state.selectedTab, HomeTab.users);
      expect(viewModel.state.users.length, 8);
      expect(viewModel.state.scrollPositions.length, 2);
    });

    test('switch tab changes selected tab', () {
      viewModel.switchTab(HomeTab.chatHistory);
      expect(viewModel.state.selectedTab, HomeTab.chatHistory);
      
      viewModel.switchTab(HomeTab.users);
      expect(viewModel.state.selectedTab, HomeTab.users);
    });

    test('add user increases user list', () {
      final initialCount = viewModel.state.users.length;
      viewModel.addUser('Test User');
      
      expect(viewModel.state.users.length, initialCount + 1);
      expect(viewModel.state.users.last.name, 'Test User');
    });

    test('does not add user with empty name', () {
      final initialCount = viewModel.state.users.length;
      viewModel.addUser('');
      
      expect(viewModel.state.users.length, initialCount);
    });
  });
}