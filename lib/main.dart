import 'package:flutter/material.dart';

void main() => runApp(const SocialLiveApp());

class SocialLiveApp extends StatelessWidget {
  const SocialLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Social Live',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF4F8B)),
        useMaterial3: true,
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final _pages = const [
    _FeedTab(title: 'Tavsiya qilish', subtitle: 'Yaqin atrofdagi profillar'),
    _FeedTab(title: 'Lahzalar', subtitle: 'Foto postlar va izohlar'),
    _FeedTab(title: 'Jonli', subtitle: 'Faol video efirlar'),
    _FeedTab(title: 'Chatlar', subtitle: 'Xabarlar va tashriflar'),
    _FeedTab(title: 'Men', subtitle: 'Profil · Tangalar · Olmoslar · SVIP'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_pages[_index].title)),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Bosh'),
          NavigationDestination(icon: Icon(Icons.photo_library_outlined), label: 'Lahza'),
          NavigationDestination(icon: Icon(Icons.videocam_outlined), label: 'Jonli'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Men'),
        ],
      ),
    );
  }
}

class _FeedTab extends StatelessWidget {
  final String title;
  final String subtitle;
  const _FeedTab({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(subtitle),
            trailing: FilledButton(onPressed: () {}, child: const Text('Hi')),
          ),
        ),
      ],
    );
  }
}
