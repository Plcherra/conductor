import "package:flutter_riverpod/flutter_riverpod.dart";

final shellTabProvider = NotifierProvider<ShellTabController, int>(
  ShellTabController.new,
);

class ShellTabController extends Notifier<int> {
  static const chat = 0;
  static const services = 1;
  static const accounts = 2;
  static const profile = 3;

  @override
  int build() => chat;

  void open(int tab) => state = tab;
}
